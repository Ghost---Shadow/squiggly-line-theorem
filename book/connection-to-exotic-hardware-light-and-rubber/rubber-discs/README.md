# Squeezed rubber discs as plates you can set by hand

**Source:** [Steve Mould's video on photoelastic discs](https://www.youtube.com/watch?v=FaxbxdI64UM)
(watched 2 Dec 2026). The notes
below are a summary in my own words. The transcript is kept locally in
`book/connection-to-exotic-hardware-light-and-rubber/polarizers/data/sources/` (ignored by git), not in the repository.
Every physical statement here is **recollected** from the video or from textbook
optics and is not checked against a paper.

> **Why it matters.** A plate that can be set by hand would make the optical classifier trainable after
> it is built. Squeezed rubber might serve.
>
> **Where it fits.** Background notes for an aside into hardware. [A plate of squeezed rubber discs: how
> one disc works](../rubber-disc-plate/README.md) does the mathematics of one disc.

## What the video shows

- A disc of clear rubber, put between two polarizers, looks the same at every
  angle when it is relaxed: its long molecules point every way.
- Squeezed, the molecules line up a little. Light vibrating along one direction
  then travels a little slower than light vibrating across it. The disc is now a
  weak wave plate: it does not block either direction, it delays one against
  the other.
- That delay turns linear light into circular light, then into linear light
  turned by 90°, then back, as the squeeze grows. Between crossed polarizers you
  see dark and bright fringes that move outward as the force rises.
- Packed discs under load show where the force goes: thin branching force
  chains carry almost all of it, and some discs carry none ("rattlers").
  Hard plastic and glass keep stresses frozen in, and show the same fringes.

## Why it matters here

The polarizer classifier of the chapter [Layers as polarizers](../polarizers/README.md)
([../polarizer-classifier/README.md](../polarizer-classifier/README.md)) is a stack of plates whose
angles are trained on a computer and then made. A squeezed disc is a wave plate
whose strength (the delay) and axis (the direction of the squeeze) are set by a
force, not by manufacture. An array of discs is then a plate that can be set,
reset and set again by hand: "training" means choosing the pressures.

What the video does not settle, and the plan must:

- **The discs touch.** In a packing, pushing one disc moves the force on its
  neighbours (the force chains). Pressures are then not independent weights.
- **The delay is not uniform** across one disc: it is largest where the force
  enters. A disc is a pattern of wave plates, not one.
- **The size of the effect.** How much delay a given force gives (the
  stress-optic constant of the rubber) is not in the video.

The plan is in [the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md),
section "Priority: rubber discs".

## Our contributions

Nothing new: this page is a summary of a video and of textbook optics.

- **Known.** Photoelasticity: stressed rubber or plastic between two polarizers shows fringes, and packed discs carry load along force chains (Steve Mould's video, which the page cites).
