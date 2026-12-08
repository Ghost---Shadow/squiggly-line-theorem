# Wall-pressed discs: turned polarizers, a random polarizer film, and stacks of plates

Predictions and stop rule, written on 8 Dec 2026 before any of these runs. The author
asked for two things after the one-plate result (`PREDICTIONS-packed-discs.md`, part 2):
"random polarizer rotations" and "a stack of plates, maybe 1 layer is not enough".

**How "random polarizer rotations" is read** (my decision; the author did not say which):
both of these are run.

- **Turn:** the packing turned against the two polarizers by an angle other than 0 and
  45 degrees, including a random angle per plate in a stack.
- **Film:** the second polarizer replaced by a film whose direction is random at every
  pixel, fixed and not trained (something that could be printed once).

## What is run

Everything as in part 2 of `PREDICTIONS-packed-discs.md` (the trained numbers are the wall
pushes only; recipe of `results/recipe.json`, 4 epochs, batch 100, same data), on the
graphics card. Baselines already measured, mean of three seeds: `square_aligned` 0.104,
`square_diagonal` 0.539, `honeycomb` 0.147, printed plate `linear3` 0.879.

- **Turn sweep, one plate.** Square packing at 11.25, 22.5 and 33.75 degrees, seed 0 only.
  Honeycomb at 11.25, 22.5 and 33.75 degrees, seed 0 only, and at 45 degrees with seeds
  0, 1, 2.
- **Film, one plate.** `square_film` and `honeycomb_film`: packing along the first
  polarizer (turn 0), the film in place of the second polarizer; film angles uniform in
  [0, 180) degrees, seeded by the run's seed. Seeds 0, 1, 2.
- **Stacks.** Plates one after another with the gap between plates that `pol_stack3`
  uses, no polarizer between them, the vertical polarizer after the last plate. Each plate
  has its own wall pushes. Seeds 0, 1, 2.
  - `square_stack2`, `square_stack3`: square packing, every plate at 45 degrees.
  - `square_stack3_random_turns`: three plates, each turned by its own random angle,
    uniform in [0, 90) degrees, seeded.
  - `honeycomb_stack3`: three honeycomb plates at 45 degrees.

## Predictions

Accuracy is test accuracy; with three seeds, the mean.

- **T1, the turn of a square packing changes the brightness and little else.** At 11.25,
  22.5 and 33.75 degrees the accuracy is within 0.05 of 0.539, and the light on the
  screen is in order: less at 11.25 than at 22.5 than at 33.75 than at 45. (Reason: the
  light a disc passes is `sin(2 × axis)/2 × (1 − exp(i × delay))`
  (`disc_on_horizontal_light`); turning a square packing by `t` multiplies every disc's
  light by the same `sin(2t)`, so the picture on the screen is the same, dimmer.)
- **T2, a turned honeycomb is better than an aligned one, and still below the square
  packing.** `honeycomb` at 45 degrees is at least 0.05 above 0.147 and below 0.539. (A
  guess: aligned, most of its axes lie along a polarizer.)
- **F1, a random film lights the aligned square packing.** `square_film` is at least 0.20
  and below 0.539. (Reason: Theorem 6 no longer applies, so light passes; but a random
  film scatters it.)
- **F2.** `honeycomb_film` is at least 0.05 above 0.147. (A guess.)
- **S1, a second plate helps.** `square_stack2` is at least 0.05 above 0.539, and
  `square_stack3` is not more than 0.02 below `square_stack2`. (Reason: two rank-one
  masks with a gap between them are not one rank-one mask.)
- **S2, stacks of wall-pressed plates stay below the printed plate.** `square_stack3` is
  at least 0.05 below 0.879.
- **S3, random turns per plate neither help nor hurt much.** `square_stack3_random_turns`
  is within 0.10 of `square_stack3`. (A guess.)
- **S4.** `honeycomb_stack3` is above the one-plate honeycomb at 45 degrees and below
  `square_stack3`. (A guess.)

## Stop rule

Each device is run once with the recipe above, not tuned. A failed prediction is reported
as failed. The sweep has one seed, so T1 is a statement about seed 0.

## Verdict

(appended after the run)
