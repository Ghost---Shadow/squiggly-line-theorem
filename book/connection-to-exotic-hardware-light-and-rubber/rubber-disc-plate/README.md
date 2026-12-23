# A plate of squeezed rubber discs: how one disc works

> **Why it matters.** Before a plate of discs can be trained, one disc has to be understood: what a
> squeeze does to the light.
>
> **Where it fits.** An aside into hardware, after [Squeezed rubber discs as plates you can set by
> hand](../rubber-discs/README.md). [Rubber discs packed in a frame: the pressure comes from the
> walls](../packed-discs/README.md) puts many discs together.

Written on 2 Dec 2026. The idea comes from [Steve Mould's video on photoelastic discs](https://www.youtube.com/watch?v=FaxbxdI64UM);
what the video shows, and what it does not settle, is in [../rubber-discs/README.md](../rubber-discs/README.md). The plan is in
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md), under
"Priority: rubber discs". Every proof below is in
[`book/connection-to-exotic-hardware-light-and-rubber/polarizers/RubberDisc.lean`](../polarizers/RubberDisc.lean).

Marks: **proved** (a Lean theorem of that name checks), **recollected** (physics
from memory or from the video, not checked against a source), **my reading**.

## The physics, and what is assumed

- **Recollected.** A relaxed disc of clear rubber treats every direction of
  vibration the same. Squeezed, it delays light that vibrates across the
  squeeze against light that vibrates along it. The delay grows with the force,
  in proportion for small forces (the stress-optic law). The constant of that
  proportion for a given rubber is not known here.
- **Assumed.** One disc is one uniform wave plate. A real disc is not uniform:
  the delay is largest where the force enters. The page treats each disc as a
  single point, as the polarizer plate of the chapter [Layers as polarizers](../polarizers/README.md) treats each pixel.
- **The model.** Light at one point is two complex numbers, the across part and
  the up part, as in `TrainedPlate.lean`. A disc with its axis at `axis_angle`
  and a delay `delay` splits the light into the part along the axis and the
  part across it, leaves the first alone, and multiplies the second by
  `exp(delay · i)` (`PASS_THROUGH_WAVE_PLATE`).

## What one disc does

### A relaxed disc changes nothing

**Statement.** With no delay, the light leaves as it came, whatever the axis.

**Why.** Splitting the light along a turned axis and putting it back together
gives the light again, because `cos² + sin² = 1`.

**Lean:** `relaxed_disc_changes_nothing`.

### A disc keeps all the light

**Statement.** The brightness that leaves a disc equals the brightness that came
in, for any axis and any delay.

**Why.** Turning the light to the axis keeps its brightness, a delay changes a
part's phase and not its size, and turning back keeps the brightness again.

**So:** a disc blocks nothing. A polarizer plate blocks the part across its axis.
This is the difference that matters for the classifier: the disc plate shapes
the light by phase, not by throwing it away.

**Lean:** `disc_keeps_all_the_light`, with `turning_keeps_the_brightness` and
`turning_back_keeps_the_brightness`.

### A disc between crossed polarizers

**Statement.** Send horizontal light of brightness one through a disc, then
through a vertical polarizer. What is left has amplitude
`sin(2 · axis_angle) / 2 · (1 − exp(delay · i))`, and brightness

    sin(2 · axis_angle)² · sin(delay / 2)²

**Why.** The vertical polarizer keeps the up part. Writing the disc out for
horizontal light gives that up part directly. Its brightness is the square of
`sin(2 · axis_angle) / 2` times `|1 − exp(delay · i)|² = 4 · sin(delay / 2)²`.

**So:** a disc is dark when it is squeezed along either polarizer, and brightest
when it is squeezed on the diagonal to half a wave. This is the dark and bright
fringes of the video, at one point.

**Lean:** `disc_on_horizontal_light`, `disc_between_crossed_polarizers`.

### A half-wave disc is twice a polarizer plate

**Statement.** Squeeze a disc to a delay of exactly half a wave. Then, between
crossed polarizers, a disc at any angle passes twice the amplitude of the
polarizer plate of the chapter [Layers as polarizers](../polarizers/README.md) at the same angle, with the same sign. That is
four times the light.

**Why.** At half a wave, `exp(delay · i) = −1`, so the amplitude above is
`sin(2 · axis_angle)`. The polarizer plate passes `sin(2 · axis_angle) / 2`
(`plate_between_crossed_polarizers`).

**So:** an array of half-wave discs, each turned to its own angle, does what the
printed plate does, with four times the light reaching the screen. The angle of
a disc is the direction of its squeeze, so this needs discs that are each
squeezed the same amount in a direction of their own (**my reading**: that is
hard to do by hand; the easier setting is a fixed direction and a force of each
disc's own, which gives the amplitude `−i · exp(i · delay / 2) · sin(delay / 2)`
on the diagonal: a size set by the force, and a phase that comes with it).

**Lean:** `half_wave_disc_is_twice_a_polarizer_plate`.

### The fringes wrap

**Statement.** A delay of one more full wave gives the same light.

**So:** squeezing harder does not keep changing the disc. Only the delay modulo
one wave counts, and a reader setting the discs by hand can see where in the
wave each one is by its colour (**recollected**: the fringes are coloured in white
light because each colour has its own wavelength).

**Lean:** `squeezing_one_more_wave_changes_nothing`.

### A squeeze across is a negative squeeze

**Statement.** Turning the direction of the squeeze by a quarter turn gives the
light of the same squeeze with the delay negated, times one phase that is the
same at every point.

**Why.** The along part and the across part swap roles. Delaying the across
part by `delay` is then the same as delaying the along part by `delay`, which is
a phase for all the light, times a delay of `−delay` on the across part.

**So:** a phase that is the same everywhere does not change the pattern on the
screen. So the settings of a disc are a direction modulo a half turn and a
delay, and squeezing across is how to get a negative delay.

**Lean:** `squeeze_across_is_a_negative_squeeze`.

## What this does not say

- **Nothing about touching discs.** Every statement is about one disc on its own.
  In a packing, the force on one disc depends on its neighbours (the force
  chains of the video). Then the settings are not free. The page
  [Rubber discs packed in a frame](../packed-discs/README.md) takes that up: it proves
  some facts about the contacts and measures, in a simulation, what such an array can
  compute.
- **The trained plates cannot be built.** The plates trained on the digits
  (`book/connection-to-exotic-hardware-light-and-rubber/polarizers/rubber_discs.ipynb`, the chapter [Layers as polarizers](../polarizers/README.md)) set every disc's squeeze
  on its own, as if each disc had its own clamp. A disc in the middle of a plate
  cannot be squeezed alone: the pressure comes from the walls (the author's
  correction, 3 Dec 2026). Their numbers are a ceiling for a plate pressed from
  its walls. The page [Rubber discs packed in a frame](../packed-discs/README.md) trains
  such a plate through its wall pushes: a square packing turned an eighth of a turn, 192
  pushes, scored 0.539 on the digits (**measured**, 3 seeds, simulation).
- **Nothing about a real rubber.** The size of the delay for a given force, and
  how far a disc can be squeezed before it wraps more than a reader can follow,
  are not known here.
- **Nothing about light spreading.** These are statements at one point. What the
  whole array does to a digit, with the light spreading between the plate and
  the screen, is the simulation's job (the Python files of the optics pages).

## How this meets the squiggly line

A disc plate is a plate of settings that are trained by gradient descent, like
every network in the book. `disc_keeps_all_the_light` says the disc version of
the classifier is a lossless plate, so its settings move the light around and do
not throw it away. The trained settings are a squiggly line across the plate,
and the fringes wrapping says that line is read modulo one wave.

## Our contributions

Nothing new: this page is the textbook account of one wave plate between polarizers, written for a squeezed disc.

- **Known.** A squeezed transparent disc is a wave plate, by the stress-optic law of photoelasticity.
- **Known.** The brightness of a wave plate between crossed polarizers is sin²(2 × axis angle) × sin²(delay / 2).
